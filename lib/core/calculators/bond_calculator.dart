import 'dart:math';
import 'financial_calculator.dart';

/// Bond pricing and analytics calculator
class BondCalculator {
  BondCalculator._();

  /// Calculate Bond Price
  static CalculationResult calculateBondPrice({
    required double faceValue,
    required double couponRate,
    required double ytm,
    required int yearsToMaturity,
    int paymentsPerYear = 2,
  }) {
    final steps = <String>[];

    final couponPayment = (faceValue * couponRate) / paymentsPerYear;
    final periodicRate = ytm / paymentsPerYear;
    final totalPeriods = yearsToMaturity * paymentsPerYear;

    steps.add('Given:');
    steps.add('  Face Value (FV) = \$${_formatNumber(faceValue)}');
    steps.add('  Coupon Rate = ${_formatPercent(couponRate)}');
    steps.add('  Yield to Maturity (YTM) = ${_formatPercent(ytm)}');
    steps.add('  Years to Maturity = $yearsToMaturity');
    steps.add('  Payments per Year = $paymentsPerYear (${paymentsPerYear == 2 ? "Semi-annual" : paymentsPerYear == 1 ? "Annual" : "Quarterly"})');
    steps.add('');

    steps.add('Step 1: Calculate periodic values');
    steps.add('  Coupon Payment = \$${_formatNumber(faceValue)} × ${_formatPercent(couponRate)} / $paymentsPerYear');
    steps.add('  Coupon Payment = \$${_formatNumber(couponPayment)}');
    steps.add('');
    steps.add('  Periodic Rate = ${_formatPercent(ytm)} / $paymentsPerYear = ${_formatPercent(periodicRate)}');
    steps.add('  Total Periods = $yearsToMaturity × $paymentsPerYear = $totalPeriods');
    steps.add('');

    // PV of coupons (annuity)
    final annuityFactor = (1 - pow(1 + periodicRate, -totalPeriods)) / periodicRate;
    final pvCoupons = couponPayment * annuityFactor;
    steps.add('Step 2: Calculate PV of Coupon Payments');
    steps.add('  Formula: PV = C × [(1 - (1+r)^-n) / r]');
    steps.add('  Annuity Factor = [1 - (1+${_formatDecimal(periodicRate)})^-$totalPeriods] / ${_formatDecimal(periodicRate)}');
    steps.add('  Annuity Factor = ${_formatDecimal(annuityFactor)}');
    steps.add('  PV of Coupons = \$${_formatNumber(couponPayment)} × ${_formatDecimal(annuityFactor)}');
    steps.add('  PV of Coupons = \$${_formatNumber(pvCoupons)}');
    steps.add('');

    // PV of face value
    final discountFactor = pow(1 + periodicRate, totalPeriods);
    final pvFace = faceValue / discountFactor;
    steps.add('Step 3: Calculate PV of Face Value');
    steps.add('  Formula: PV = FV / (1+r)^n');
    steps.add('  PV of Face Value = \$${_formatNumber(faceValue)} / (1+${_formatDecimal(periodicRate)})^$totalPeriods');
    steps.add('  PV of Face Value = \$${_formatNumber(faceValue)} / ${_formatDecimal(discountFactor)}');
    steps.add('  PV of Face Value = \$${_formatNumber(pvFace)}');
    steps.add('');

    // Total bond price
    final bondPrice = pvCoupons + pvFace;
    steps.add('Step 4: Calculate Total Bond Price');
    steps.add('  Bond Price = PV of Coupons + PV of Face Value');
    steps.add('  Bond Price = \$${_formatNumber(pvCoupons)} + \$${_formatNumber(pvFace)}');
    steps.add('  Bond Price = \$${_formatNumber(bondPrice)}');
    steps.add('');

    // Interpretation
    final priceRatio = bondPrice / faceValue;
    String priceType;
    if (priceRatio > 1.001) {
      priceType = 'Premium';
    } else if (priceRatio < 0.999) {
      priceType = 'Discount';
    } else {
      priceType = 'Par';
    }

    steps.add('The bond is trading at a $priceType (${_formatPercent(priceRatio - 1)} ${priceType == "Premium" ? "above" : priceType == "Discount" ? "below" : "at"} par)');

    return CalculationResult(
      value: bondPrice,
      steps: steps,
      formula: 'Bond Price = C × [(1-(1+r)^-n)/r] + FV/(1+r)^n',
      givenValues: {
        'Face Value': faceValue,
        'Coupon Rate': couponRate,
        'YTM': ytm,
        'Years': yearsToMaturity,
      },
      interpretation: 'Bond trades at $priceType because YTM ${ytm > couponRate ? ">" : ytm < couponRate ? "<" : "="} Coupon Rate',
    );
  }

  /// Calculate Current Yield
  static CalculationResult calculateCurrentYield({
    required double annualCoupon,
    required double currentPrice,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Annual Coupon = \$${_formatNumber(annualCoupon)}');
    steps.add('  Current Price = \$${_formatNumber(currentPrice)}');
    steps.add('');

    steps.add('Formula: Current Yield = Annual Coupon / Current Price');
    steps.add('');

    final currentYield = annualCoupon / currentPrice;
    steps.add('Calculation:');
    steps.add('  Current Yield = \$${_formatNumber(annualCoupon)} / \$${_formatNumber(currentPrice)}');
    steps.add('  Current Yield = ${_formatPercent(currentYield)}');

    return CalculationResult(
      value: currentYield,
      steps: steps,
      formula: 'Current Yield = Annual Coupon / Current Price',
      givenValues: {
        'Annual Coupon': annualCoupon,
        'Current Price': currentPrice,
      },
    );
  }

  /// Calculate Macaulay Duration
  static CalculationResult calculateMacaulayDuration({
    required double faceValue,
    required double couponRate,
    required double ytm,
    required int yearsToMaturity,
    int paymentsPerYear = 2,
  }) {
    final steps = <String>[];

    final couponPayment = (faceValue * couponRate) / paymentsPerYear;
    final periodicRate = ytm / paymentsPerYear;
    final totalPeriods = yearsToMaturity * paymentsPerYear;

    steps.add('Given:');
    steps.add('  Face Value = \$${_formatNumber(faceValue)}');
    steps.add('  Coupon Rate = ${_formatPercent(couponRate)}');
    steps.add('  YTM = ${_formatPercent(ytm)}');
    steps.add('  Years to Maturity = $yearsToMaturity');
    steps.add('  Payments per Year = $paymentsPerYear');
    steps.add('');

    steps.add('Formula: Macaulay Duration = Σ[t × PV(CFₜ)] / Bond Price');
    steps.add('');

    // Calculate bond price and weighted sum
    double bondPrice = 0;
    double weightedSum = 0;

    steps.add('Step 1: Calculate PV of each cash flow and weight by time');

    for (int t = 1; t <= totalPeriods; t++) {
      double cashFlow = couponPayment;
      if (t == totalPeriods) {
        cashFlow += faceValue;
      }

      final pvCF = cashFlow / pow(1 + periodicRate, t);
      bondPrice += pvCF;
      weightedSum += t * pvCF;

      if (t <= 3 || t == totalPeriods) {
        steps.add('  Period $t: CF = \$${_formatNumber(cashFlow)}, PV = \$${_formatNumber(pvCF)}, Weighted = ${_formatNumber(t * pvCF)}');
      } else if (t == 4) {
        steps.add('  ...');
      }
    }

    steps.add('');
    steps.add('Step 2: Sum of weighted PVs = ${_formatNumber(weightedSum)}');
    steps.add('Step 3: Bond Price = \$${_formatNumber(bondPrice)}');
    steps.add('');

    // Duration in periods
    final durationPeriods = weightedSum / bondPrice;
    // Duration in years
    final durationYears = durationPeriods / paymentsPerYear;

    steps.add('Step 4: Calculate Macaulay Duration');
    steps.add('  Duration (periods) = ${_formatNumber(weightedSum)} / \$${_formatNumber(bondPrice)}');
    steps.add('  Duration (periods) = ${_formatDecimal(durationPeriods)}');
    steps.add('');
    steps.add('  Duration (years) = ${_formatDecimal(durationPeriods)} / $paymentsPerYear');
    steps.add('  Duration (years) = ${_formatDecimal(durationYears)} years');

    return CalculationResult(
      value: durationYears,
      steps: steps,
      formula: 'Macaulay Duration = Σ[t × PV(CFₜ)] / Bond Price',
      givenValues: {
        'Face Value': faceValue,
        'Coupon Rate': couponRate,
        'YTM': ytm,
        'Years': yearsToMaturity,
      },
      interpretation: 'The weighted average time to receive bond cash flows is ${_formatDecimal(durationYears)} years',
    );
  }

  /// Calculate Modified Duration
  static CalculationResult calculateModifiedDuration({
    required double macaulayDuration,
    required double ytm,
    int paymentsPerYear = 2,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Macaulay Duration = ${_formatDecimal(macaulayDuration)} years');
    steps.add('  YTM = ${_formatPercent(ytm)}');
    steps.add('  Payments per Year = $paymentsPerYear');
    steps.add('');

    steps.add('Formula: Modified Duration = Macaulay Duration / (1 + YTM/m)');
    steps.add('  where m = payments per year');
    steps.add('');

    final periodicRate = ytm / paymentsPerYear;
    final modifiedDuration = macaulayDuration / (1 + periodicRate);

    steps.add('Calculation:');
    steps.add('  Modified Duration = ${_formatDecimal(macaulayDuration)} / (1 + ${_formatDecimal(periodicRate)})');
    steps.add('  Modified Duration = ${_formatDecimal(modifiedDuration)} years');
    steps.add('');
    steps.add('Interpretation:');
    steps.add('  For a 1% change in yield, bond price changes by approximately ${_formatPercent(modifiedDuration / 100)}');

    return CalculationResult(
      value: modifiedDuration,
      steps: steps,
      formula: 'Modified Duration = Macaulay Duration / (1 + YTM/m)',
      givenValues: {
        'Macaulay Duration': macaulayDuration,
        'YTM': ytm,
        'Payments/Year': paymentsPerYear,
      },
      interpretation: 'For a 1% change in yield, bond price changes by ~${_formatPercent(modifiedDuration / 100)}',
    );
  }

  /// Calculate Convexity
  static CalculationResult calculateConvexity({
    required double faceValue,
    required double couponRate,
    required double ytm,
    required int yearsToMaturity,
    int paymentsPerYear = 2,
  }) {
    final steps = <String>[];

    final couponPayment = (faceValue * couponRate) / paymentsPerYear;
    final periodicRate = ytm / paymentsPerYear;
    final totalPeriods = yearsToMaturity * paymentsPerYear;

    steps.add('Given:');
    steps.add('  Face Value = \$${_formatNumber(faceValue)}');
    steps.add('  Coupon Rate = ${_formatPercent(couponRate)}');
    steps.add('  YTM = ${_formatPercent(ytm)}');
    steps.add('  Years to Maturity = $yearsToMaturity');
    steps.add('');

    steps.add('Formula: Convexity = Σ[t(t+1) × PV(CFₜ)] / [P × (1+r)² × m²]');
    steps.add('');

    double bondPrice = 0;
    double convexitySum = 0;

    for (int t = 1; t <= totalPeriods; t++) {
      double cashFlow = couponPayment;
      if (t == totalPeriods) {
        cashFlow += faceValue;
      }

      final pvCF = cashFlow / pow(1 + periodicRate, t);
      bondPrice += pvCF;
      convexitySum += t * (t + 1) * pvCF;
    }

    final convexity = convexitySum / (bondPrice * pow(1 + periodicRate, 2) * pow(paymentsPerYear, 2));

    steps.add('Calculation:');
    steps.add('  Σ[t(t+1) × PV(CFₜ)] = ${_formatNumber(convexitySum)}');
    steps.add('  Bond Price = \$${_formatNumber(bondPrice)}');
    steps.add('  Convexity = ${_formatNumber(convexitySum)} / [${_formatNumber(bondPrice)} × (1+${_formatDecimal(periodicRate)})² × $paymentsPerYear²]');
    steps.add('  Convexity = ${_formatDecimal(convexity)}');

    return CalculationResult(
      value: convexity,
      steps: steps,
      formula: 'Convexity = Σ[t(t+1) × PV(CFₜ)] / [P × (1+r)² × m²]',
      givenValues: {
        'Face Value': faceValue,
        'Coupon Rate': couponRate,
        'YTM': ytm,
        'Years': yearsToMaturity,
      },
      interpretation: 'Higher convexity means more curvature in price-yield relationship',
    );
  }

  /// Calculate approximate price change using duration and convexity
  static CalculationResult calculatePriceChange({
    required double currentPrice,
    required double modifiedDuration,
    required double convexity,
    required double yieldChange,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Current Price = \$${_formatNumber(currentPrice)}');
    steps.add('  Modified Duration = ${_formatDecimal(modifiedDuration)}');
    steps.add('  Convexity = ${_formatDecimal(convexity)}');
    steps.add('  Yield Change = ${_formatPercent(yieldChange)}');
    steps.add('');

    steps.add('Formula: %ΔP ≈ -Duration × Δy + 0.5 × Convexity × (Δy)²');
    steps.add('');

    // Duration effect
    final durationEffect = -modifiedDuration * yieldChange;
    steps.add('Step 1: Duration Effect');
    steps.add('  = -${_formatDecimal(modifiedDuration)} × ${_formatDecimal(yieldChange)}');
    steps.add('  = ${_formatPercent(durationEffect)}');
    steps.add('');

    // Convexity effect
    final convexityEffect = 0.5 * convexity * pow(yieldChange, 2);
    steps.add('Step 2: Convexity Effect');
    steps.add('  = 0.5 × ${_formatDecimal(convexity)} × (${_formatDecimal(yieldChange)})²');
    steps.add('  = ${_formatPercent(convexityEffect)}');
    steps.add('');

    // Total percentage change
    final percentChange = durationEffect + convexityEffect;
    steps.add('Step 3: Total Percentage Change');
    steps.add('  = ${_formatPercent(durationEffect)} + ${_formatPercent(convexityEffect)}');
    steps.add('  = ${_formatPercent(percentChange)}');
    steps.add('');

    // Dollar change
    final dollarChange = currentPrice * percentChange;
    final newPrice = currentPrice + dollarChange;
    steps.add('Step 4: Calculate New Price');
    steps.add('  Dollar Change = \$${_formatNumber(currentPrice)} × ${_formatPercent(percentChange)}');
    steps.add('  Dollar Change = \$${_formatNumber(dollarChange)}');
    steps.add('  New Price = \$${_formatNumber(currentPrice)} + \$${_formatNumber(dollarChange)}');
    steps.add('  New Price ≈ \$${_formatNumber(newPrice)}');

    return CalculationResult(
      value: newPrice,
      steps: steps,
      formula: '%ΔP ≈ -Duration × Δy + 0.5 × Convexity × (Δy)²',
      givenValues: {
        'Current Price': currentPrice,
        'Modified Duration': modifiedDuration,
        'Convexity': convexity,
        'Yield Change': yieldChange,
      },
      interpretation: 'Price changes from \$${_formatNumber(currentPrice)} to \$${_formatNumber(newPrice)} (${_formatPercent(percentChange)})',
    );
  }

  // Helper methods
  static String _formatNumber(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    }
    return value.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  static String _formatDecimal(num value) {
    return value.toStringAsFixed(4);
  }

  static String _formatPercent(double value) {
    return '${(value * 100).toStringAsFixed(2)}%';
  }
}
