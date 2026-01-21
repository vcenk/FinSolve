import 'dart:math';
import 'financial_calculator.dart';

/// Options pricing and derivatives calculator
class OptionsCalculator {
  OptionsCalculator._();

  /// Calculate Black-Scholes Call Option Price
  static CalculationResult calculateBlackScholesCall({
    required double stockPrice,
    required double strikePrice,
    required double timeToExpiry,
    required double riskFreeRate,
    required double volatility,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Stock Price (S) = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Strike Price (K) = \$${strikePrice.toStringAsFixed(2)}');
    steps.add('  Time to Expiry (T) = ${timeToExpiry.toStringAsFixed(2)} years');
    steps.add('  Risk-Free Rate (r) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Volatility (σ) = ${_formatPercent(volatility)}');
    steps.add('');

    steps.add('Black-Scholes Formula:');
    steps.add('  C = S × N(d₁) - K × e^(-rT) × N(d₂)');
    steps.add('');
    steps.add('Where:');
    steps.add('  d₁ = [ln(S/K) + (r + σ²/2)T] / (σ√T)');
    steps.add('  d₂ = d₁ - σ√T');
    steps.add('');

    // Calculate d1
    final sqrtT = sqrt(timeToExpiry);
    final d1 = (log(stockPrice / strikePrice) +
            (riskFreeRate + pow(volatility, 2) / 2) * timeToExpiry) /
        (volatility * sqrtT);

    steps.add('Step 1: Calculate d₁');
    steps.add('  d₁ = [ln(${stockPrice.toStringAsFixed(2)}/${strikePrice.toStringAsFixed(2)}) + (${_formatPercent(riskFreeRate)} + ${_formatPercent(volatility)}²/2) × ${timeToExpiry.toStringAsFixed(2)}] / (${_formatPercent(volatility)} × √${timeToExpiry.toStringAsFixed(2)})');
    steps.add('  d₁ = ${d1.toStringAsFixed(4)}');
    steps.add('');

    // Calculate d2
    final d2 = d1 - volatility * sqrtT;
    steps.add('Step 2: Calculate d₂');
    steps.add('  d₂ = ${d1.toStringAsFixed(4)} - ${_formatPercent(volatility)} × √${timeToExpiry.toStringAsFixed(2)}');
    steps.add('  d₂ = ${d2.toStringAsFixed(4)}');
    steps.add('');

    // Calculate N(d1) and N(d2) using cumulative normal distribution
    final nd1 = _normalCDF(d1);
    final nd2 = _normalCDF(d2);
    steps.add('Step 3: Calculate N(d₁) and N(d₂)');
    steps.add('  N(d₁) = N(${d1.toStringAsFixed(4)}) = ${nd1.toStringAsFixed(4)}');
    steps.add('  N(d₂) = N(${d2.toStringAsFixed(4)}) = ${nd2.toStringAsFixed(4)}');
    steps.add('');

    // Calculate present value of strike
    final pvStrike = strikePrice * exp(-riskFreeRate * timeToExpiry);
    steps.add('Step 4: Calculate PV of Strike Price');
    steps.add('  PV(K) = ${strikePrice.toStringAsFixed(2)} × e^(-${_formatPercent(riskFreeRate)} × ${timeToExpiry.toStringAsFixed(2)})');
    steps.add('  PV(K) = \$${pvStrike.toStringAsFixed(2)}');
    steps.add('');

    // Calculate call price
    final callPrice = stockPrice * nd1 - pvStrike * nd2;
    steps.add('Step 5: Calculate Call Option Price');
    steps.add('  C = S × N(d₁) - PV(K) × N(d₂)');
    steps.add('  C = ${stockPrice.toStringAsFixed(2)} × ${nd1.toStringAsFixed(4)} - ${pvStrike.toStringAsFixed(2)} × ${nd2.toStringAsFixed(4)}');
    steps.add('  C = \$${callPrice.toStringAsFixed(2)}');

    return CalculationResult(
      value: callPrice,
      steps: steps,
      formula: 'C = S × N(d₁) - K × e^(-rT) × N(d₂)',
      givenValues: {
        'S': stockPrice,
        'K': strikePrice,
        'T': timeToExpiry,
        'r': riskFreeRate,
        'σ': volatility,
      },
    );
  }

  /// Calculate Black-Scholes Put Option Price
  static CalculationResult calculateBlackScholesPut({
    required double stockPrice,
    required double strikePrice,
    required double timeToExpiry,
    required double riskFreeRate,
    required double volatility,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Stock Price (S) = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Strike Price (K) = \$${strikePrice.toStringAsFixed(2)}');
    steps.add('  Time to Expiry (T) = ${timeToExpiry.toStringAsFixed(2)} years');
    steps.add('  Risk-Free Rate (r) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Volatility (σ) = ${_formatPercent(volatility)}');
    steps.add('');

    steps.add('Black-Scholes Put Formula:');
    steps.add('  P = K × e^(-rT) × N(-d₂) - S × N(-d₁)');
    steps.add('');

    // Calculate d1 and d2
    final sqrtT = sqrt(timeToExpiry);
    final d1 = (log(stockPrice / strikePrice) +
            (riskFreeRate + pow(volatility, 2) / 2) * timeToExpiry) /
        (volatility * sqrtT);
    final d2 = d1 - volatility * sqrtT;

    steps.add('Step 1: Calculate d₁ and d₂');
    steps.add('  d₁ = ${d1.toStringAsFixed(4)}');
    steps.add('  d₂ = ${d2.toStringAsFixed(4)}');
    steps.add('');

    // Calculate N(-d1) and N(-d2)
    final nNegD1 = _normalCDF(-d1);
    final nNegD2 = _normalCDF(-d2);
    steps.add('Step 2: Calculate N(-d₁) and N(-d₂)');
    steps.add('  N(-d₁) = ${nNegD1.toStringAsFixed(4)}');
    steps.add('  N(-d₂) = ${nNegD2.toStringAsFixed(4)}');
    steps.add('');

    // Calculate present value of strike
    final pvStrike = strikePrice * exp(-riskFreeRate * timeToExpiry);
    steps.add('Step 3: Calculate PV of Strike Price');
    steps.add('  PV(K) = \$${pvStrike.toStringAsFixed(2)}');
    steps.add('');

    // Calculate put price
    final putPrice = pvStrike * nNegD2 - stockPrice * nNegD1;
    steps.add('Step 4: Calculate Put Option Price');
    steps.add('  P = PV(K) × N(-d₂) - S × N(-d₁)');
    steps.add('  P = ${pvStrike.toStringAsFixed(2)} × ${nNegD2.toStringAsFixed(4)} - ${stockPrice.toStringAsFixed(2)} × ${nNegD1.toStringAsFixed(4)}');
    steps.add('  P = \$${putPrice.toStringAsFixed(2)}');

    return CalculationResult(
      value: putPrice,
      steps: steps,
      formula: 'P = K × e^(-rT) × N(-d₂) - S × N(-d₁)',
      givenValues: {
        'S': stockPrice,
        'K': strikePrice,
        'T': timeToExpiry,
        'r': riskFreeRate,
        'σ': volatility,
      },
    );
  }

  /// Calculate Put-Call Parity
  static CalculationResult calculatePutCallParity({
    required double callPrice,
    required double stockPrice,
    required double strikePrice,
    required double riskFreeRate,
    required double timeToExpiry,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Call Price (C) = \$${callPrice.toStringAsFixed(2)}');
    steps.add('  Stock Price (S) = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Strike Price (K) = \$${strikePrice.toStringAsFixed(2)}');
    steps.add('  Risk-Free Rate (r) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Time to Expiry (T) = ${timeToExpiry.toStringAsFixed(2)} years');
    steps.add('');

    steps.add('Put-Call Parity Formula:');
    steps.add('  P = C - S + K × e^(-rT)');
    steps.add('');

    final pvStrike = strikePrice * exp(-riskFreeRate * timeToExpiry);
    steps.add('Step 1: Calculate PV of Strike Price');
    steps.add('  PV(K) = ${strikePrice.toStringAsFixed(2)} × e^(-${_formatPercent(riskFreeRate)} × ${timeToExpiry.toStringAsFixed(2)})');
    steps.add('  PV(K) = \$${pvStrike.toStringAsFixed(2)}');
    steps.add('');

    final putPrice = callPrice - stockPrice + pvStrike;
    steps.add('Step 2: Calculate Put Price');
    steps.add('  P = ${callPrice.toStringAsFixed(2)} - ${stockPrice.toStringAsFixed(2)} + ${pvStrike.toStringAsFixed(2)}');
    steps.add('  P = \$${putPrice.toStringAsFixed(2)}');

    return CalculationResult(
      value: putPrice,
      steps: steps,
      formula: 'P = C - S + K × e^(-rT)',
      givenValues: {
        'C': callPrice,
        'S': stockPrice,
        'K': strikePrice,
        'r': riskFreeRate,
        'T': timeToExpiry,
      },
    );
  }

  /// Calculate Option Greeks - Delta
  static CalculationResult calculateDelta({
    required double stockPrice,
    required double strikePrice,
    required double timeToExpiry,
    required double riskFreeRate,
    required double volatility,
    required bool isCall,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Stock Price (S) = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Strike Price (K) = \$${strikePrice.toStringAsFixed(2)}');
    steps.add('  Time to Expiry (T) = ${timeToExpiry.toStringAsFixed(2)} years');
    steps.add('  Risk-Free Rate (r) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Volatility (σ) = ${_formatPercent(volatility)}');
    steps.add('  Option Type: ${isCall ? "Call" : "Put"}');
    steps.add('');

    steps.add('Delta Formula:');
    steps.add('  Call Delta = N(d₁)');
    steps.add('  Put Delta = N(d₁) - 1');
    steps.add('');

    final sqrtT = sqrt(timeToExpiry);
    final d1 = (log(stockPrice / strikePrice) +
            (riskFreeRate + pow(volatility, 2) / 2) * timeToExpiry) /
        (volatility * sqrtT);

    steps.add('Step 1: Calculate d₁');
    steps.add('  d₁ = ${d1.toStringAsFixed(4)}');
    steps.add('');

    final nd1 = _normalCDF(d1);
    double delta;
    if (isCall) {
      delta = nd1;
      steps.add('Step 2: Calculate Call Delta');
      steps.add('  Delta = N(d₁) = ${delta.toStringAsFixed(4)}');
    } else {
      delta = nd1 - 1;
      steps.add('Step 2: Calculate Put Delta');
      steps.add('  Delta = N(d₁) - 1 = ${nd1.toStringAsFixed(4)} - 1 = ${delta.toStringAsFixed(4)}');
    }
    steps.add('');

    steps.add('Interpretation:');
    steps.add('  For a \$1 change in stock price, option price changes by \$${delta.abs().toStringAsFixed(4)}');

    return CalculationResult(
      value: delta,
      steps: steps,
      formula: isCall ? 'Delta = N(d₁)' : 'Delta = N(d₁) - 1',
      givenValues: {
        'S': stockPrice,
        'K': strikePrice,
        'T': timeToExpiry,
        'r': riskFreeRate,
        'σ': volatility,
      },
    );
  }

  /// Calculate Binomial Option Price (One Period)
  static CalculationResult calculateBinomialOnePeriod({
    required double stockPrice,
    required double strikePrice,
    required double upFactor,
    required double downFactor,
    required double riskFreeRate,
    required bool isCall,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Stock Price (S) = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Strike Price (K) = \$${strikePrice.toStringAsFixed(2)}');
    steps.add('  Up Factor (u) = ${upFactor.toStringAsFixed(4)}');
    steps.add('  Down Factor (d) = ${downFactor.toStringAsFixed(4)}');
    steps.add('  Risk-Free Rate (r) = ${_formatPercent(riskFreeRate)}');
    steps.add('  Option Type: ${isCall ? "Call" : "Put"}');
    steps.add('');

    // Calculate up and down stock prices
    final upPrice = stockPrice * upFactor;
    final downPrice = stockPrice * downFactor;
    steps.add('Step 1: Calculate possible stock prices');
    steps.add('  Up Price (Su) = ${stockPrice.toStringAsFixed(2)} × ${upFactor.toStringAsFixed(4)} = \$${upPrice.toStringAsFixed(2)}');
    steps.add('  Down Price (Sd) = ${stockPrice.toStringAsFixed(2)} × ${downFactor.toStringAsFixed(4)} = \$${downPrice.toStringAsFixed(2)}');
    steps.add('');

    // Calculate option payoffs
    double upPayoff, downPayoff;
    if (isCall) {
      upPayoff = max(0, upPrice - strikePrice);
      downPayoff = max(0, downPrice - strikePrice);
    } else {
      upPayoff = max(0, strikePrice - upPrice);
      downPayoff = max(0, strikePrice - downPrice);
    }
    steps.add('Step 2: Calculate option payoffs');
    steps.add('  Up Payoff = max(0, ${isCall ? "Su - K" : "K - Su"}) = \$${upPayoff.toStringAsFixed(2)}');
    steps.add('  Down Payoff = max(0, ${isCall ? "Sd - K" : "K - Sd"}) = \$${downPayoff.toStringAsFixed(2)}');
    steps.add('');

    // Calculate risk-neutral probability
    final p = (1 + riskFreeRate - downFactor) / (upFactor - downFactor);
    steps.add('Step 3: Calculate risk-neutral probability');
    steps.add('  p = (1 + r - d) / (u - d)');
    steps.add('  p = (1 + ${_formatPercent(riskFreeRate)} - ${downFactor.toStringAsFixed(4)}) / (${upFactor.toStringAsFixed(4)} - ${downFactor.toStringAsFixed(4)})');
    steps.add('  p = ${p.toStringAsFixed(4)}');
    steps.add('');

    // Calculate option price
    final optionPrice = (p * upPayoff + (1 - p) * downPayoff) / (1 + riskFreeRate);
    steps.add('Step 4: Calculate option price');
    steps.add('  Option Price = [p × Cu + (1-p) × Cd] / (1+r)');
    steps.add('  Option Price = [${p.toStringAsFixed(4)} × ${upPayoff.toStringAsFixed(2)} + ${(1 - p).toStringAsFixed(4)} × ${downPayoff.toStringAsFixed(2)}] / (1+${_formatPercent(riskFreeRate)})');
    steps.add('  Option Price = \$${optionPrice.toStringAsFixed(2)}');

    return CalculationResult(
      value: optionPrice,
      steps: steps,
      formula: 'Option Price = [p × Cu + (1-p) × Cd] / (1+r)',
      givenValues: {
        'S': stockPrice,
        'K': strikePrice,
        'u': upFactor,
        'd': downFactor,
        'r': riskFreeRate,
      },
    );
  }

  /// Calculate Intrinsic Value
  static CalculationResult calculateIntrinsicValue({
    required double stockPrice,
    required double strikePrice,
    required bool isCall,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Stock Price (S) = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Strike Price (K) = \$${strikePrice.toStringAsFixed(2)}');
    steps.add('  Option Type: ${isCall ? "Call" : "Put"}');
    steps.add('');

    double intrinsicValue;
    if (isCall) {
      steps.add('Formula: Intrinsic Value (Call) = max(0, S - K)');
      intrinsicValue = max(0, stockPrice - strikePrice);
      steps.add('  = max(0, ${stockPrice.toStringAsFixed(2)} - ${strikePrice.toStringAsFixed(2)})');
    } else {
      steps.add('Formula: Intrinsic Value (Put) = max(0, K - S)');
      intrinsicValue = max(0, strikePrice - stockPrice);
      steps.add('  = max(0, ${strikePrice.toStringAsFixed(2)} - ${stockPrice.toStringAsFixed(2)})');
    }
    steps.add('  = \$${intrinsicValue.toStringAsFixed(2)}');
    steps.add('');

    String moneyness;
    if (intrinsicValue > 0) {
      moneyness = 'In-the-Money (ITM)';
    } else if (stockPrice == strikePrice) {
      moneyness = 'At-the-Money (ATM)';
    } else {
      moneyness = 'Out-of-the-Money (OTM)';
    }
    steps.add('Option is $moneyness');

    return CalculationResult(
      value: intrinsicValue,
      steps: steps,
      formula: isCall ? 'max(0, S - K)' : 'max(0, K - S)',
      givenValues: {
        'S': stockPrice,
        'K': strikePrice,
      },
      interpretation: moneyness,
    );
  }

  /// Cumulative normal distribution function approximation
  static double _normalCDF(double x) {
    const a1 = 0.254829592;
    const a2 = -0.284496736;
    const a3 = 1.421413741;
    const a4 = -1.453152027;
    const a5 = 1.061405429;
    const p = 0.3275911;

    final sign = x < 0 ? -1 : 1;
    x = x.abs() / sqrt(2);

    final t = 1.0 / (1.0 + p * x);
    final y = 1.0 -
        (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * exp(-x * x);

    return 0.5 * (1.0 + sign * y);
  }

  static String _formatPercent(double value) {
    return '${(value * 100).toStringAsFixed(2)}%';
  }
}
