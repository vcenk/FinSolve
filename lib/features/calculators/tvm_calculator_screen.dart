import 'package:flutter/material.dart';

import '../../core/calculators/financial_calculator.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/calculation_result_view.dart';

class TVMCalculatorScreen extends StatefulWidget {
  const TVMCalculatorScreen({super.key});

  @override
  State<TVMCalculatorScreen> createState() => _TVMCalculatorScreenState();
}

class _TVMCalculatorScreenState extends State<TVMCalculatorScreen> {
  final _pvController = TextEditingController();
  final _fvController = TextEditingController();
  final _pmtController = TextEditingController();
  final _rateController = TextEditingController();
  final _periodsController = TextEditingController();

  String _solveFor = 'PV';
  bool _isAnnuityDue = false;
  CalculationResult? _result;

  final List<String> _solveOptions = ['PV', 'FV', 'PMT', 'N', 'I/Y'];

  @override
  void dispose() {
    _pvController.dispose();
    _fvController.dispose();
    _pmtController.dispose();
    _rateController.dispose();
    _periodsController.dispose();
    super.dispose();
  }

  void _calculate() {
    final pv = double.tryParse(_pvController.text) ?? 0;
    final fv = double.tryParse(_fvController.text) ?? 0;
    final pmt = double.tryParse(_pmtController.text) ?? 0;
    final rate = (double.tryParse(_rateController.text) ?? 0) / 100;
    final periods = int.tryParse(_periodsController.text) ?? 0;

    CalculationResult? result;

    switch (_solveFor) {
      case 'PV':
        result = FinancialCalculator.calculatePV(
          futureValue: fv,
          rate: rate,
          periods: periods,
          payment: pmt,
          isAnnuityDue: _isAnnuityDue,
        );
        break;
      case 'FV':
        result = FinancialCalculator.calculateFV(
          presentValue: pv,
          rate: rate,
          periods: periods,
          payment: pmt,
          isAnnuityDue: _isAnnuityDue,
        );
        break;
      case 'PMT':
        result = FinancialCalculator.calculatePMT(
          presentValue: pv,
          futureValue: fv,
          rate: rate,
          periods: periods,
          isAnnuityDue: _isAnnuityDue,
        );
        break;
      // Add NPV and IRR cases
    }

    setState(() {
      _result = result;
    });
  }

  void _clear() {
    setState(() {
      _pvController.clear();
      _fvController.clear();
      _pmtController.clear();
      _rateController.clear();
      _periodsController.clear();
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TVM Calculator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _clear,
            tooltip: 'Clear',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Solve For Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solve For',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: _solveOptions.map((option) {
                        final isSelected = _solveFor == option;
                        return ChoiceChip(
                          label: Text(option),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _solveFor = option);
                            }
                          },
                          selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                        );
                      }).toList(),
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
                    if (_solveFor != 'PV')
                      _buildInputField(
                        controller: _pvController,
                        label: 'Present Value (PV)',
                        prefix: '\$',
                      ),
                    if (_solveFor != 'FV')
                      _buildInputField(
                        controller: _fvController,
                        label: 'Future Value (FV)',
                        prefix: '\$',
                      ),
                    if (_solveFor != 'PMT')
                      _buildInputField(
                        controller: _pmtController,
                        label: 'Payment (PMT)',
                        prefix: '\$',
                      ),
                    if (_solveFor != 'I/Y')
                      _buildInputField(
                        controller: _rateController,
                        label: 'Interest Rate (I/Y)',
                        suffix: '%',
                      ),
                    if (_solveFor != 'N')
                      _buildInputField(
                        controller: _periodsController,
                        label: 'Number of Periods (N)',
                        isInteger: true,
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Checkbox(
                          value: _isAnnuityDue,
                          onChanged: (value) {
                            setState(() => _isAnnuityDue = value ?? false);
                          },
                        ),
                        const Text('Annuity Due (payments at beginning)'),
                      ],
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

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    String? prefix,
    String? suffix,
    bool isInteger = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(
          decimal: !isInteger,
          signed: true,
        ),
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefix,
          suffixText: suffix,
        ),
      ),
    );
  }
}
