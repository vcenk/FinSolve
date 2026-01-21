import 'dart:math';
import 'financial_calculator.dart';

/// Portfolio management and CAPM calculator
class PortfolioCalculator {
  PortfolioCalculator._();

  /// Calculate CAPM Expected Return
  /// E(R) = Rf + β × (Rm - Rf)
  static CalculationResult calculateCAPM({
    required double riskFreeRate,
    required double marketReturn,
    required double beta,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Risk-Free Rate (Rf) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Market Return (Rm) = ${_formatPercent(marketReturn)}');
    steps.add('  Beta (β) = ${beta.toStringAsFixed(2)}');
    steps.add('');

    steps.add('Formula: E(R) = Rf + β × (Rm - Rf)');
    steps.add('');

    // Market risk premium
    final marketPremium = marketReturn - riskFreeRate;
    steps.add('Step 1: Calculate Market Risk Premium');
    steps.add('  Market Premium = Rm - Rf');
    steps.add('  Market Premium = ${_formatPercent(marketReturn)} - ${_formatPercent(riskFreeRate)}');
    steps.add('  Market Premium = ${_formatPercent(marketPremium)}');
    steps.add('');

    // Expected return
    final expectedReturn = riskFreeRate + beta * marketPremium;
    steps.add('Step 2: Calculate Expected Return');
    steps.add('  E(R) = ${_formatPercent(riskFreeRate)} + ${beta.toStringAsFixed(2)} × ${_formatPercent(marketPremium)}');
    steps.add('  E(R) = ${_formatPercent(riskFreeRate)} + ${_formatPercent(beta * marketPremium)}');
    steps.add('  E(R) = ${_formatPercent(expectedReturn)}');
    steps.add('');

    // Interpretation
    String interpretation;
    if (beta > 1) {
      interpretation = 'β > 1: Stock is more volatile than the market';
    } else if (beta < 1 && beta > 0) {
      interpretation = 'β < 1: Stock is less volatile than the market';
    } else if (beta == 1) {
      interpretation = 'β = 1: Stock moves with the market';
    } else {
      interpretation = 'β < 0: Stock moves inversely to the market';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: expectedReturn,
      steps: steps,
      formula: 'E(R) = Rf + β × (Rm - Rf)',
      givenValues: {
        'Rf': riskFreeRate,
        'Rm': marketReturn,
        'β': beta,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate Portfolio Beta
  static CalculationResult calculatePortfolioBeta({
    required List<double> weights,
    required List<double> betas,
    List<String>? assetNames,
  }) {
    final steps = <String>[];

    if (weights.length != betas.length) {
      return CalculationResult(
        value: 0,
        steps: ['Error: Number of weights must equal number of betas'],
      );
    }

    final names = assetNames ?? List.generate(weights.length, (i) => 'Asset ${i + 1}');

    steps.add('Given:');
    for (int i = 0; i < weights.length; i++) {
      steps.add('  ${names[i]}: Weight = ${_formatPercent(weights[i])}, β = ${betas[i].toStringAsFixed(2)}');
    }
    steps.add('');

    steps.add('Formula: Portfolio β = Σ(wᵢ × βᵢ)');
    steps.add('');

    double portfolioBeta = 0;
    steps.add('Calculation:');
    for (int i = 0; i < weights.length; i++) {
      final contribution = weights[i] * betas[i];
      portfolioBeta += contribution;
      steps.add('  ${names[i]}: ${_formatPercent(weights[i])} × ${betas[i].toStringAsFixed(2)} = ${contribution.toStringAsFixed(4)}');
    }
    steps.add('');
    steps.add('Portfolio β = ${portfolioBeta.toStringAsFixed(4)}');

    return CalculationResult(
      value: portfolioBeta,
      steps: steps,
      formula: 'Portfolio β = Σ(wᵢ × βᵢ)',
      givenValues: {
        'Weights': weights,
        'Betas': betas,
      },
    );
  }

  /// Calculate Portfolio Return
  static CalculationResult calculatePortfolioReturn({
    required List<double> weights,
    required List<double> returns,
    List<String>? assetNames,
  }) {
    final steps = <String>[];

    if (weights.length != returns.length) {
      return CalculationResult(
        value: 0,
        steps: ['Error: Number of weights must equal number of returns'],
      );
    }

    final names = assetNames ?? List.generate(weights.length, (i) => 'Asset ${i + 1}');

    steps.add('Given:');
    for (int i = 0; i < weights.length; i++) {
      steps.add('  ${names[i]}: Weight = ${_formatPercent(weights[i])}, Return = ${_formatPercent(returns[i])}');
    }
    steps.add('');

    steps.add('Formula: Portfolio Return = Σ(wᵢ × Rᵢ)');
    steps.add('');

    double portfolioReturn = 0;
    steps.add('Calculation:');
    for (int i = 0; i < weights.length; i++) {
      final contribution = weights[i] * returns[i];
      portfolioReturn += contribution;
      steps.add('  ${names[i]}: ${_formatPercent(weights[i])} × ${_formatPercent(returns[i])} = ${_formatPercent(contribution)}');
    }
    steps.add('');
    steps.add('Portfolio Return = ${_formatPercent(portfolioReturn)}');

    return CalculationResult(
      value: portfolioReturn,
      steps: steps,
      formula: 'Portfolio Return = Σ(wᵢ × Rᵢ)',
      givenValues: {
        'Weights': weights,
        'Returns': returns,
      },
    );
  }

  /// Calculate Two-Asset Portfolio Variance
  static CalculationResult calculateTwoAssetVariance({
    required double weight1,
    required double std1,
    required double std2,
    required double correlation,
  }) {
    final steps = <String>[];
    final weight2 = 1 - weight1;

    steps.add('Given:');
    steps.add('  Weight of Asset 1 (w₁) = ${_formatPercent(weight1)}');
    steps.add('  Weight of Asset 2 (w₂) = ${_formatPercent(weight2)}');
    steps.add('  Std. Dev. of Asset 1 (σ₁) = ${_formatPercent(std1)}');
    steps.add('  Std. Dev. of Asset 2 (σ₂) = ${_formatPercent(std2)}');
    steps.add('  Correlation (ρ) = ${correlation.toStringAsFixed(4)}');
    steps.add('');

    steps.add('Formula: σ²ₚ = w₁²σ₁² + w₂²σ₂² + 2w₁w₂σ₁σ₂ρ');
    steps.add('');

    // Components
    final term1 = pow(weight1, 2) * pow(std1, 2);
    final term2 = pow(weight2, 2) * pow(std2, 2);
    final term3 = 2 * weight1 * weight2 * std1 * std2 * correlation;

    steps.add('Step 1: Calculate each component');
    steps.add('  w₁²σ₁² = ${_formatPercent(weight1)}² × ${_formatPercent(std1)}² = ${_formatDecimal(term1)}');
    steps.add('  w₂²σ₂² = ${_formatPercent(weight2)}² × ${_formatPercent(std2)}² = ${_formatDecimal(term2)}');
    steps.add('  2w₁w₂σ₁σ₂ρ = 2 × ${_formatPercent(weight1)} × ${_formatPercent(weight2)} × ${_formatPercent(std1)} × ${_formatPercent(std2)} × ${correlation.toStringAsFixed(4)}');
    steps.add('            = ${_formatDecimal(term3)}');
    steps.add('');

    final variance = term1 + term2 + term3;
    final stdDev = sqrt(variance);

    steps.add('Step 2: Sum the components');
    steps.add('  σ²ₚ = ${_formatDecimal(term1)} + ${_formatDecimal(term2)} + ${_formatDecimal(term3)}');
    steps.add('  σ²ₚ = ${_formatDecimal(variance)}');
    steps.add('');
    steps.add('Step 3: Calculate Standard Deviation');
    steps.add('  σₚ = √${_formatDecimal(variance)}');
    steps.add('  σₚ = ${_formatPercent(stdDev)}');

    return CalculationResult(
      value: variance,
      steps: steps,
      formula: 'σ²ₚ = w₁²σ₁² + w₂²σ₂² + 2w₁w₂σ₁σ₂ρ',
      givenValues: {
        'w₁': weight1,
        'w₂': weight2,
        'σ₁': std1,
        'σ₂': std2,
        'ρ': correlation,
      },
    );
  }

  /// Calculate Sharpe Ratio
  static CalculationResult calculateSharpeRatio({
    required double portfolioReturn,
    required double riskFreeRate,
    required double standardDeviation,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Portfolio Return (Rₚ) = ${_formatPercent(portfolioReturn)}');
    steps.add('  Risk-Free Rate (Rf) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Standard Deviation (σₚ) = ${_formatPercent(standardDeviation)}');
    steps.add('');

    steps.add('Formula: Sharpe Ratio = (Rₚ - Rf) / σₚ');
    steps.add('');

    final excessReturn = portfolioReturn - riskFreeRate;
    steps.add('Step 1: Calculate Excess Return');
    steps.add('  Excess Return = ${_formatPercent(portfolioReturn)} - ${_formatPercent(riskFreeRate)}');
    steps.add('  Excess Return = ${_formatPercent(excessReturn)}');
    steps.add('');

    final sharpeRatio = excessReturn / standardDeviation;
    steps.add('Step 2: Calculate Sharpe Ratio');
    steps.add('  Sharpe Ratio = ${_formatPercent(excessReturn)} / ${_formatPercent(standardDeviation)}');
    steps.add('  Sharpe Ratio = ${sharpeRatio.toStringAsFixed(4)}');
    steps.add('');

    String interpretation;
    if (sharpeRatio > 1) {
      interpretation = 'Sharpe > 1: Good risk-adjusted return';
    } else if (sharpeRatio > 0.5) {
      interpretation = 'Sharpe 0.5-1: Acceptable risk-adjusted return';
    } else if (sharpeRatio > 0) {
      interpretation = 'Sharpe 0-0.5: Below average risk-adjusted return';
    } else {
      interpretation = 'Sharpe < 0: Negative excess return';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: sharpeRatio,
      steps: steps,
      formula: 'Sharpe Ratio = (Rₚ - Rf) / σₚ',
      givenValues: {
        'Rₚ': portfolioReturn,
        'Rf': riskFreeRate,
        'σₚ': standardDeviation,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate Treynor Ratio
  static CalculationResult calculateTreynorRatio({
    required double portfolioReturn,
    required double riskFreeRate,
    required double beta,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Portfolio Return (Rₚ) = ${_formatPercent(portfolioReturn)}');
    steps.add('  Risk-Free Rate (Rf) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Portfolio Beta (β) = ${beta.toStringAsFixed(2)}');
    steps.add('');

    steps.add('Formula: Treynor Ratio = (Rₚ - Rf) / β');
    steps.add('');

    final excessReturn = portfolioReturn - riskFreeRate;
    steps.add('Step 1: Calculate Excess Return');
    steps.add('  Excess Return = ${_formatPercent(portfolioReturn)} - ${_formatPercent(riskFreeRate)}');
    steps.add('  Excess Return = ${_formatPercent(excessReturn)}');
    steps.add('');

    final treynorRatio = excessReturn / beta;
    steps.add('Step 2: Calculate Treynor Ratio');
    steps.add('  Treynor Ratio = ${_formatPercent(excessReturn)} / ${beta.toStringAsFixed(2)}');
    steps.add('  Treynor Ratio = ${_formatPercent(treynorRatio)}');

    return CalculationResult(
      value: treynorRatio,
      steps: steps,
      formula: 'Treynor Ratio = (Rₚ - Rf) / β',
      givenValues: {
        'Rₚ': portfolioReturn,
        'Rf': riskFreeRate,
        'β': beta,
      },
      interpretation: 'Excess return per unit of systematic risk',
    );
  }

  /// Calculate Jensen\'s Alpha
  static CalculationResult calculateJensensAlpha({
    required double actualReturn,
    required double riskFreeRate,
    required double marketReturn,
    required double beta,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Actual Return (Rₚ) = ${_formatPercent(actualReturn)}');
    steps.add('  Risk-Free Rate (Rf) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Market Return (Rm) = ${_formatPercent(marketReturn)}');
    steps.add('  Portfolio Beta (β) = ${beta.toStringAsFixed(2)}');
    steps.add('');

    steps.add('Formula: Alpha = Rₚ - [Rf + β × (Rm - Rf)]');
    steps.add('');

    // Expected return from CAPM
    final marketPremium = marketReturn - riskFreeRate;
    final expectedReturn = riskFreeRate + beta * marketPremium;

    steps.add('Step 1: Calculate Expected Return (CAPM)');
    steps.add('  E(R) = Rf + β × (Rm - Rf)');
    steps.add('  E(R) = ${_formatPercent(riskFreeRate)} + ${beta.toStringAsFixed(2)} × ${_formatPercent(marketPremium)}');
    steps.add('  E(R) = ${_formatPercent(expectedReturn)}');
    steps.add('');

    final alpha = actualReturn - expectedReturn;
    steps.add('Step 2: Calculate Alpha');
    steps.add('  Alpha = ${_formatPercent(actualReturn)} - ${_formatPercent(expectedReturn)}');
    steps.add('  Alpha = ${_formatPercent(alpha)}');
    steps.add('');

    String interpretation;
    if (alpha > 0) {
      interpretation = 'α > 0: Portfolio outperformed CAPM expectation (positive alpha)';
    } else if (alpha < 0) {
      interpretation = 'α < 0: Portfolio underperformed CAPM expectation (negative alpha)';
    } else {
      interpretation = 'α = 0: Portfolio performed exactly as CAPM predicted';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: alpha,
      steps: steps,
      formula: 'Alpha = Rₚ - [Rf + β × (Rm - Rf)]',
      givenValues: {
        'Rₚ': actualReturn,
        'Rf': riskFreeRate,
        'Rm': marketReturn,
        'β': beta,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate Information Ratio
  static CalculationResult calculateInformationRatio({
    required double portfolioReturn,
    required double benchmarkReturn,
    required double trackingError,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Portfolio Return (Rₚ) = ${_formatPercent(portfolioReturn)}');
    steps.add('  Benchmark Return (Rb) = ${_formatPercent(benchmarkReturn)}');
    steps.add('  Tracking Error (σ) = ${_formatPercent(trackingError)}');
    steps.add('');

    steps.add('Formula: Information Ratio = (Rₚ - Rb) / Tracking Error');
    steps.add('');

    final activeReturn = portfolioReturn - benchmarkReturn;
    steps.add('Step 1: Calculate Active Return');
    steps.add('  Active Return = ${_formatPercent(portfolioReturn)} - ${_formatPercent(benchmarkReturn)}');
    steps.add('  Active Return = ${_formatPercent(activeReturn)}');
    steps.add('');

    final informationRatio = activeReturn / trackingError;
    steps.add('Step 2: Calculate Information Ratio');
    steps.add('  IR = ${_formatPercent(activeReturn)} / ${_formatPercent(trackingError)}');
    steps.add('  IR = ${informationRatio.toStringAsFixed(4)}');

    return CalculationResult(
      value: informationRatio,
      steps: steps,
      formula: 'IR = (Rₚ - Rb) / Tracking Error',
      givenValues: {
        'Rₚ': portfolioReturn,
        'Rb': benchmarkReturn,
        'Tracking Error': trackingError,
      },
      interpretation: 'Active return per unit of active risk',
    );
  }

  // Helper methods
  static String _formatPercent(double value) {
    return '${(value * 100).toStringAsFixed(2)}%';
  }

  static String _formatDecimal(num value) {
    return value.toStringAsFixed(6);
  }
}
