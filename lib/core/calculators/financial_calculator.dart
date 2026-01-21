import 'dart:math';

/// Result from a financial calculation
class CalculationResult {
  const CalculationResult({
    required this.value,
    required this.steps,
    this.formula,
    this.givenValues,
    this.interpretation,
  });

  final double value;
  final List<String> steps;
  final String? formula;
  final Map<String, dynamic>? givenValues;
  final String? interpretation;

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'steps': steps,
      'formula': formula,
      'given_values': givenValues,
      'interpretation': interpretation,
    };
  }
}

/// Main financial calculator class with step-by-step solutions
class FinancialCalculator {
  FinancialCalculator._();

  // ============================================================
  // TIME VALUE OF MONEY
  // ============================================================

  /// Calculate Present Value
  /// PV = FV / (1 + r)^n
  static CalculationResult calculatePV({
    required double futureValue,
    required double rate,
    required int periods,
    double payment = 0,
    bool isAnnuityDue = false,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Future Value (FV) = \$${_formatNumber(futureValue)}');
    steps.add('  Interest Rate (r) = ${_formatPercent(rate)}');
    steps.add('  Number of Periods (n) = $periods');
    if (payment != 0) {
      steps.add('  Payment (PMT) = \$${_formatNumber(payment)}');
      steps.add('  Annuity Type = ${isAnnuityDue ? "Annuity Due" : "Ordinary Annuity"}');
    }
    steps.add('');

    double pv;
    if (payment == 0) {
      // Simple PV calculation
      steps.add('Formula: PV = FV / (1 + r)^n');
      steps.add('');
      final discountFactor = pow(1 + rate, periods);
      steps.add('Step 1: Calculate discount factor');
      steps.add('  (1 + ${_formatDecimal(rate)})^$periods = ${_formatDecimal(discountFactor)}');
      steps.add('');
      steps.add('Step 2: Calculate Present Value');
      pv = futureValue / discountFactor;
      steps.add('  PV = ${_formatNumber(futureValue)} / ${_formatDecimal(discountFactor)}');
      steps.add('  PV = \$${_formatNumber(pv)}');
    } else {
      // PV with annuity
      steps.add('Formula: PV = PMT × [(1 - (1+r)^-n) / r] + FV / (1+r)^n');
      steps.add('');

      // PV of annuity
      double pvAnnuity = payment * ((1 - pow(1 + rate, -periods)) / rate);
      if (isAnnuityDue) {
        pvAnnuity *= (1 + rate);
        steps.add('Step 1: Calculate PV of Annuity Due');
        steps.add('  PV_annuity = PMT × [(1 - (1+r)^-n) / r] × (1+r)');
      } else {
        steps.add('Step 1: Calculate PV of Ordinary Annuity');
        steps.add('  PV_annuity = PMT × [(1 - (1+r)^-n) / r]');
      }
      steps.add('  PV_annuity = ${_formatNumber(payment)} × [(1 - (1+${_formatDecimal(rate)})^-$periods) / ${_formatDecimal(rate)}]');
      steps.add('  PV_annuity = \$${_formatNumber(pvAnnuity)}');
      steps.add('');

      // PV of FV
      final pvFV = futureValue / pow(1 + rate, periods);
      steps.add('Step 2: Calculate PV of Future Value');
      steps.add('  PV_FV = ${_formatNumber(futureValue)} / (1+${_formatDecimal(rate)})^$periods');
      steps.add('  PV_FV = \$${_formatNumber(pvFV)}');
      steps.add('');

      pv = pvAnnuity + pvFV;
      steps.add('Step 3: Total Present Value');
      steps.add('  PV = \$${_formatNumber(pvAnnuity)} + \$${_formatNumber(pvFV)}');
      steps.add('  PV = \$${_formatNumber(pv)}');
    }

    return CalculationResult(
      value: pv,
      steps: steps,
      formula: payment == 0
          ? 'PV = FV / (1 + r)^n'
          : 'PV = PMT × [(1 - (1+r)^-n) / r] + FV / (1+r)^n',
      givenValues: {
        'FV': futureValue,
        'r': rate,
        'n': periods,
        if (payment != 0) 'PMT': payment,
      },
    );
  }

  /// Calculate Future Value
  /// FV = PV × (1 + r)^n
  static CalculationResult calculateFV({
    required double presentValue,
    required double rate,
    required int periods,
    double payment = 0,
    bool isAnnuityDue = false,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Present Value (PV) = \$${_formatNumber(presentValue)}');
    steps.add('  Interest Rate (r) = ${_formatPercent(rate)}');
    steps.add('  Number of Periods (n) = $periods');
    if (payment != 0) {
      steps.add('  Payment (PMT) = \$${_formatNumber(payment)}');
      steps.add('  Annuity Type = ${isAnnuityDue ? "Annuity Due" : "Ordinary Annuity"}');
    }
    steps.add('');

    double fv;
    if (payment == 0) {
      steps.add('Formula: FV = PV × (1 + r)^n');
      steps.add('');
      final growthFactor = pow(1 + rate, periods);
      steps.add('Step 1: Calculate growth factor');
      steps.add('  (1 + ${_formatDecimal(rate)})^$periods = ${_formatDecimal(growthFactor)}');
      steps.add('');
      steps.add('Step 2: Calculate Future Value');
      fv = presentValue * growthFactor;
      steps.add('  FV = ${_formatNumber(presentValue)} × ${_formatDecimal(growthFactor)}');
      steps.add('  FV = \$${_formatNumber(fv)}');
    } else {
      steps.add('Formula: FV = PV × (1+r)^n + PMT × [((1+r)^n - 1) / r]');
      steps.add('');

      // FV of PV
      final fvPV = presentValue * pow(1 + rate, periods);
      steps.add('Step 1: Calculate FV of Present Value');
      steps.add('  FV_PV = ${_formatNumber(presentValue)} × (1+${_formatDecimal(rate)})^$periods');
      steps.add('  FV_PV = \$${_formatNumber(fvPV)}');
      steps.add('');

      // FV of annuity
      double fvAnnuity = payment * ((pow(1 + rate, periods) - 1) / rate);
      if (isAnnuityDue) {
        fvAnnuity *= (1 + rate);
        steps.add('Step 2: Calculate FV of Annuity Due');
      } else {
        steps.add('Step 2: Calculate FV of Ordinary Annuity');
      }
      steps.add('  FV_annuity = ${_formatNumber(payment)} × [((1+${_formatDecimal(rate)})^$periods - 1) / ${_formatDecimal(rate)}]');
      steps.add('  FV_annuity = \$${_formatNumber(fvAnnuity)}');
      steps.add('');

      fv = fvPV + fvAnnuity;
      steps.add('Step 3: Total Future Value');
      steps.add('  FV = \$${_formatNumber(fvPV)} + \$${_formatNumber(fvAnnuity)}');
      steps.add('  FV = \$${_formatNumber(fv)}');
    }

    return CalculationResult(
      value: fv,
      steps: steps,
      formula: payment == 0
          ? 'FV = PV × (1 + r)^n'
          : 'FV = PV × (1+r)^n + PMT × [((1+r)^n - 1) / r]',
      givenValues: {
        'PV': presentValue,
        'r': rate,
        'n': periods,
        if (payment != 0) 'PMT': payment,
      },
    );
  }

  /// Calculate Payment (PMT)
  static CalculationResult calculatePMT({
    required double presentValue,
    required double futureValue,
    required double rate,
    required int periods,
    bool isAnnuityDue = false,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Present Value (PV) = \$${_formatNumber(presentValue)}');
    steps.add('  Future Value (FV) = \$${_formatNumber(futureValue)}');
    steps.add('  Interest Rate (r) = ${_formatPercent(rate)}');
    steps.add('  Number of Periods (n) = $periods');
    steps.add('  Annuity Type = ${isAnnuityDue ? "Annuity Due" : "Ordinary Annuity"}');
    steps.add('');

    steps.add('Formula: PMT = [PV - FV/(1+r)^n] × r / [1 - (1+r)^-n]');
    steps.add('');

    final pvFV = futureValue / pow(1 + rate, periods);
    steps.add('Step 1: Calculate PV of Future Value');
    steps.add('  PV_FV = ${_formatNumber(futureValue)} / (1+${_formatDecimal(rate)})^$periods');
    steps.add('  PV_FV = \$${_formatNumber(pvFV)}');
    steps.add('');

    final numerator = presentValue - pvFV;
    steps.add('Step 2: Calculate numerator');
    steps.add('  PV - PV_FV = ${_formatNumber(presentValue)} - ${_formatNumber(pvFV)}');
    steps.add('  = \$${_formatNumber(numerator)}');
    steps.add('');

    final annuityFactor = (1 - pow(1 + rate, -periods)) / rate;
    steps.add('Step 3: Calculate annuity factor');
    steps.add('  [1 - (1+r)^-n] / r = [1 - (1+${_formatDecimal(rate)})^-$periods] / ${_formatDecimal(rate)}');
    steps.add('  = ${_formatDecimal(annuityFactor)}');
    steps.add('');

    double pmt = numerator / annuityFactor;
    if (isAnnuityDue) {
      pmt = pmt / (1 + rate);
    }

    steps.add('Step 4: Calculate Payment');
    steps.add('  PMT = ${_formatNumber(numerator)} / ${_formatDecimal(annuityFactor)}');
    if (isAnnuityDue) {
      steps.add('  (Adjusted for annuity due)');
    }
    steps.add('  PMT = \$${_formatNumber(pmt)}');

    return CalculationResult(
      value: pmt,
      steps: steps,
      formula: 'PMT = [PV - FV/(1+r)^n] × r / [1 - (1+r)^-n]',
      givenValues: {
        'PV': presentValue,
        'FV': futureValue,
        'r': rate,
        'n': periods,
      },
    );
  }

  /// Calculate Net Present Value (NPV)
  static CalculationResult calculateNPV({
    required double initialInvestment,
    required List<double> cashFlows,
    required double discountRate,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Initial Investment: \$${_formatNumber(initialInvestment)}');
    steps.add('  Discount Rate: ${_formatPercent(discountRate)}');
    steps.add('  Cash Flows: ${cashFlows.map((cf) => '\$${_formatNumber(cf)}').join(', ')}');
    steps.add('');
    steps.add('Formula: NPV = -C₀ + Σ [CFₜ / (1+r)^t]');
    steps.add('');

    double npv = -initialInvestment;
    steps.add('Step 1: Start with initial investment');
    steps.add('  NPV = -\$${_formatNumber(initialInvestment)}');
    steps.add('');
    steps.add('Step 2: Add discounted cash flows');

    for (int t = 0; t < cashFlows.length; t++) {
      final discountedCF = cashFlows[t] / pow(1 + discountRate, t + 1);
      npv += discountedCF;
      steps.add('  Year ${t + 1}: \$${_formatNumber(cashFlows[t])} / (1+${_formatDecimal(discountRate)})^${t + 1} = \$${_formatNumber(discountedCF)}');
    }

    steps.add('');
    steps.add('Result: NPV = \$${_formatNumber(npv)}');
    steps.add('');

    final interpretation = npv > 0
        ? 'NPV > 0: Accept the project (creates value)'
        : npv < 0
            ? 'NPV < 0: Reject the project (destroys value)'
            : 'NPV = 0: Indifferent (earns exactly the required return)';
    steps.add(interpretation);

    return CalculationResult(
      value: npv,
      steps: steps,
      formula: 'NPV = -C₀ + Σ [CFₜ / (1+r)^t]',
      givenValues: {
        'C₀': initialInvestment,
        'r': discountRate,
        'Cash Flows': cashFlows,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate Internal Rate of Return (IRR) using Newton-Raphson method
  static CalculationResult calculateIRR({
    required double initialInvestment,
    required List<double> cashFlows,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Initial Investment: \$${_formatNumber(initialInvestment)}');
    steps.add('  Cash Flows: ${cashFlows.map((cf) => '\$${_formatNumber(cf)}').join(', ')}');
    steps.add('');
    steps.add('Formula: 0 = -C₀ + Σ [CFₜ / (1+IRR)^t]');
    steps.add('');
    steps.add('Method: Newton-Raphson iterative method');
    steps.add('');

    // Newton-Raphson method to find IRR
    double irr = 0.1; // Initial guess
    const maxIterations = 100;
    const tolerance = 0.0000001;

    for (int i = 0; i < maxIterations; i++) {
      double npv = -initialInvestment;
      double derivative = 0;

      for (int t = 0; t < cashFlows.length; t++) {
        final discountFactor = pow(1 + irr, t + 1);
        npv += cashFlows[t] / discountFactor;
        derivative -= (t + 1) * cashFlows[t] / pow(1 + irr, t + 2);
      }

      if (derivative == 0) break;

      final newIrr = irr - npv / derivative;

      if ((newIrr - irr).abs() < tolerance) {
        irr = newIrr;
        break;
      }
      irr = newIrr;
    }

    steps.add('Iterative calculation converged to:');
    steps.add('  IRR = ${_formatPercent(irr)}');
    steps.add('');
    steps.add('Verification: NPV at IRR should be approximately 0');

    // Verify
    double verifyNpv = -initialInvestment;
    for (int t = 0; t < cashFlows.length; t++) {
      verifyNpv += cashFlows[t] / pow(1 + irr, t + 1);
    }
    steps.add('  NPV at ${_formatPercent(irr)} = \$${_formatNumber(verifyNpv)} ≈ 0');

    return CalculationResult(
      value: irr,
      steps: steps,
      formula: '0 = -C₀ + Σ [CFₜ / (1+IRR)^t]',
      givenValues: {
        'C₀': initialInvestment,
        'Cash Flows': cashFlows,
      },
      interpretation: 'The IRR represents the discount rate that makes NPV = 0',
    );
  }

  /// Calculate Perpetuity value
  static CalculationResult calculatePerpetuity({
    required double payment,
    required double rate,
    double growthRate = 0,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Payment (PMT) = \$${_formatNumber(payment)}');
    steps.add('  Discount Rate (r) = ${_formatPercent(rate)}');
    if (growthRate > 0) {
      steps.add('  Growth Rate (g) = ${_formatPercent(growthRate)}');
    }
    steps.add('');

    double pv;
    if (growthRate == 0) {
      steps.add('Formula: PV = PMT / r (Simple Perpetuity)');
      steps.add('');
      pv = payment / rate;
      steps.add('Calculation:');
      steps.add('  PV = ${_formatNumber(payment)} / ${_formatDecimal(rate)}');
      steps.add('  PV = \$${_formatNumber(pv)}');
    } else {
      steps.add('Formula: PV = PMT / (r - g) (Growing Perpetuity)');
      steps.add('');

      if (growthRate >= rate) {
        return CalculationResult(
          value: double.infinity,
          steps: [...steps, 'Error: Growth rate must be less than discount rate for a growing perpetuity'],
          formula: 'PV = PMT / (r - g)',
        );
      }

      pv = payment / (rate - growthRate);
      steps.add('Calculation:');
      steps.add('  PV = ${_formatNumber(payment)} / (${_formatDecimal(rate)} - ${_formatDecimal(growthRate)})');
      steps.add('  PV = ${_formatNumber(payment)} / ${_formatDecimal(rate - growthRate)}');
      steps.add('  PV = \$${_formatNumber(pv)}');
    }

    return CalculationResult(
      value: pv,
      steps: steps,
      formula: growthRate == 0 ? 'PV = PMT / r' : 'PV = PMT / (r - g)',
      givenValues: {
        'PMT': payment,
        'r': rate,
        if (growthRate > 0) 'g': growthRate,
      },
    );
  }

  // ============================================================
  // HELPER FUNCTIONS
  // ============================================================

  static String _formatNumber(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value.abs() >= 1000) {
      return value.toStringAsFixed(2).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
    return value.toStringAsFixed(2);
  }

  static String _formatDecimal(num value) {
    return value.toStringAsFixed(4);
  }

  static String _formatPercent(double value) {
    return '${(value * 100).toStringAsFixed(2)}%';
  }
}
