import 'package:flutter/material.dart';

import '../../core/calculators/financial_calculator.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/calculation_result_view.dart';

class NPVCalculatorScreen extends StatefulWidget {
  const NPVCalculatorScreen({super.key});

  @override
  State<NPVCalculatorScreen> createState() => _NPVCalculatorScreenState();
}

class _NPVCalculatorScreenState extends State<NPVCalculatorScreen> {
  final _initialInvestmentController = TextEditingController();
  final _discountRateController = TextEditingController();
  final List<TextEditingController> _cashFlowControllers = [
    TextEditingController(),
  ];

  String _calculationType = 'npv';
  CalculationResult? _result;

  @override
  void dispose() {
    _initialInvestmentController.dispose();
    _discountRateController.dispose();
    for (var controller in _cashFlowControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addCashFlow() {
    setState(() {
      _cashFlowControllers.add(TextEditingController());
    });
  }

  void _removeCashFlow(int index) {
    if (_cashFlowControllers.length > 1) {
      setState(() {
        _cashFlowControllers[index].dispose();
        _cashFlowControllers.removeAt(index);
      });
    }
  }

  void _calculate() {
    final initialInvestment =
        double.tryParse(_initialInvestmentController.text) ?? 0;
    final discountRate =
        (double.tryParse(_discountRateController.text) ?? 0) / 100;
    final cashFlows = _cashFlowControllers
        .map((c) => double.tryParse(c.text) ?? 0)
        .toList();

    CalculationResult? result;

    switch (_calculationType) {
      case 'npv':
        result = FinancialCalculator.calculateNPV(
          initialInvestment: initialInvestment,
          cashFlows: cashFlows,
          discountRate: discountRate,
        );
        break;
      case 'irr':
        result = FinancialCalculator.calculateIRR(
          initialInvestment: initialInvestment,
          cashFlows: cashFlows,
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
        title: const Text('NPV / IRR Calculator'),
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
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('NPV'),
                          selected: _calculationType == 'npv',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'npv');
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('IRR'),
                          selected: _calculationType == 'irr',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'irr');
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

            // Initial Investment
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _initialInvestmentController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Initial Investment (Year 0)',
                        prefixText: '\$',
                        helperText: 'Enter as positive number',
                      ),
                    ),
                    if (_calculationType == 'npv') ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: _discountRateController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Discount Rate',
                          suffixText: '%',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Cash Flows
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cash Flows',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                        ),
                        TextButton.icon(
                          onPressed: _addCashFlow,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Year'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...List.generate(_cashFlowControllers.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _cashFlowControllers[index],
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Year ${index + 1}',
                                  prefixText: '\$',
                                ),
                              ),
                            ),
                            if (_cashFlowControllers.length > 1)
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: AppTheme.errorColor,
                                ),
                                onPressed: () => _removeCashFlow(index),
                              ),
                          ],
                        ),
                      );
                    }),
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
