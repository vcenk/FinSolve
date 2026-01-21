import 'financial_calculator.dart';

/// Financial ratios calculator for fundamental analysis
class RatioCalculator {
  RatioCalculator._();

  // ============================================================
  // LIQUIDITY RATIOS
  // ============================================================

  /// Calculate Current Ratio
  static CalculationResult calculateCurrentRatio({
    required double currentAssets,
    required double currentLiabilities,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Current Assets = \$${_formatNumber(currentAssets)}');
    steps.add('  Current Liabilities = \$${_formatNumber(currentLiabilities)}');
    steps.add('');

    steps.add('Formula: Current Ratio = Current Assets / Current Liabilities');
    steps.add('');

    final currentRatio = currentAssets / currentLiabilities;
    steps.add('Calculation:');
    steps.add('  Current Ratio = \$${_formatNumber(currentAssets)} / \$${_formatNumber(currentLiabilities)}');
    steps.add('  Current Ratio = ${currentRatio.toStringAsFixed(2)}');
    steps.add('');

    String interpretation;
    if (currentRatio >= 2) {
      interpretation = 'CR ≥ 2: Strong liquidity position';
    } else if (currentRatio >= 1) {
      interpretation = 'CR 1-2: Adequate liquidity to cover short-term obligations';
    } else {
      interpretation = 'CR < 1: May have difficulty meeting short-term obligations';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: currentRatio,
      steps: steps,
      formula: 'Current Ratio = Current Assets / Current Liabilities',
      givenValues: {
        'Current Assets': currentAssets,
        'Current Liabilities': currentLiabilities,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate Quick Ratio (Acid-Test)
  static CalculationResult calculateQuickRatio({
    required double currentAssets,
    required double inventory,
    required double currentLiabilities,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Current Assets = \$${_formatNumber(currentAssets)}');
    steps.add('  Inventory = \$${_formatNumber(inventory)}');
    steps.add('  Current Liabilities = \$${_formatNumber(currentLiabilities)}');
    steps.add('');

    steps.add('Formula: Quick Ratio = (Current Assets - Inventory) / Current Liabilities');
    steps.add('');

    final quickAssets = currentAssets - inventory;
    steps.add('Step 1: Calculate Quick Assets');
    steps.add('  Quick Assets = \$${_formatNumber(currentAssets)} - \$${_formatNumber(inventory)}');
    steps.add('  Quick Assets = \$${_formatNumber(quickAssets)}');
    steps.add('');

    final quickRatio = quickAssets / currentLiabilities;
    steps.add('Step 2: Calculate Quick Ratio');
    steps.add('  Quick Ratio = \$${_formatNumber(quickAssets)} / \$${_formatNumber(currentLiabilities)}');
    steps.add('  Quick Ratio = ${quickRatio.toStringAsFixed(2)}');
    steps.add('');

    String interpretation;
    if (quickRatio >= 1) {
      interpretation = 'QR ≥ 1: Can meet obligations without selling inventory';
    } else {
      interpretation = 'QR < 1: May need to sell inventory to meet short-term obligations';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: quickRatio,
      steps: steps,
      formula: 'Quick Ratio = (Current Assets - Inventory) / Current Liabilities',
      givenValues: {
        'Current Assets': currentAssets,
        'Inventory': inventory,
        'Current Liabilities': currentLiabilities,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate Cash Ratio
  static CalculationResult calculateCashRatio({
    required double cashAndEquivalents,
    required double currentLiabilities,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Cash & Equivalents = \$${_formatNumber(cashAndEquivalents)}');
    steps.add('  Current Liabilities = \$${_formatNumber(currentLiabilities)}');
    steps.add('');

    steps.add('Formula: Cash Ratio = Cash & Equivalents / Current Liabilities');
    steps.add('');

    final cashRatio = cashAndEquivalents / currentLiabilities;
    steps.add('Calculation:');
    steps.add('  Cash Ratio = \$${_formatNumber(cashAndEquivalents)} / \$${_formatNumber(currentLiabilities)}');
    steps.add('  Cash Ratio = ${cashRatio.toStringAsFixed(2)}');

    return CalculationResult(
      value: cashRatio,
      steps: steps,
      formula: 'Cash Ratio = Cash & Equivalents / Current Liabilities',
      givenValues: {
        'Cash & Equivalents': cashAndEquivalents,
        'Current Liabilities': currentLiabilities,
      },
    );
  }

  // ============================================================
  // PROFITABILITY RATIOS
  // ============================================================

  /// Calculate Return on Equity (ROE)
  static CalculationResult calculateROE({
    required double netIncome,
    required double shareholdersEquity,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Net Income = \$${_formatNumber(netIncome)}');
    steps.add('  Shareholders\' Equity = \$${_formatNumber(shareholdersEquity)}');
    steps.add('');

    steps.add('Formula: ROE = Net Income / Shareholders\' Equity');
    steps.add('');

    final roe = netIncome / shareholdersEquity;
    steps.add('Calculation:');
    steps.add('  ROE = \$${_formatNumber(netIncome)} / \$${_formatNumber(shareholdersEquity)}');
    steps.add('  ROE = ${_formatPercent(roe)}');
    steps.add('');
    steps.add('For every \$1 of equity, the company generates \$${(roe).toStringAsFixed(2)} in profit');

    return CalculationResult(
      value: roe,
      steps: steps,
      formula: 'ROE = Net Income / Shareholders\' Equity',
      givenValues: {
        'Net Income': netIncome,
        'Shareholders\' Equity': shareholdersEquity,
      },
    );
  }

  /// Calculate Return on Assets (ROA)
  static CalculationResult calculateROA({
    required double netIncome,
    required double totalAssets,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Net Income = \$${_formatNumber(netIncome)}');
    steps.add('  Total Assets = \$${_formatNumber(totalAssets)}');
    steps.add('');

    steps.add('Formula: ROA = Net Income / Total Assets');
    steps.add('');

    final roa = netIncome / totalAssets;
    steps.add('Calculation:');
    steps.add('  ROA = \$${_formatNumber(netIncome)} / \$${_formatNumber(totalAssets)}');
    steps.add('  ROA = ${_formatPercent(roa)}');

    return CalculationResult(
      value: roa,
      steps: steps,
      formula: 'ROA = Net Income / Total Assets',
      givenValues: {
        'Net Income': netIncome,
        'Total Assets': totalAssets,
      },
    );
  }

  /// Calculate DuPont Analysis (3-Factor)
  static CalculationResult calculateDuPont3Factor({
    required double netIncome,
    required double revenue,
    required double totalAssets,
    required double shareholdersEquity,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Net Income = \$${_formatNumber(netIncome)}');
    steps.add('  Revenue = \$${_formatNumber(revenue)}');
    steps.add('  Total Assets = \$${_formatNumber(totalAssets)}');
    steps.add('  Shareholders\' Equity = \$${_formatNumber(shareholdersEquity)}');
    steps.add('');

    steps.add('Formula: ROE = Profit Margin × Asset Turnover × Financial Leverage');
    steps.add('        ROE = (NI/Rev) × (Rev/Assets) × (Assets/Equity)');
    steps.add('');

    // Calculate components
    final profitMargin = netIncome / revenue;
    final assetTurnover = revenue / totalAssets;
    final leverage = totalAssets / shareholdersEquity;

    steps.add('Step 1: Calculate Profit Margin');
    steps.add('  Profit Margin = Net Income / Revenue');
    steps.add('  Profit Margin = \$${_formatNumber(netIncome)} / \$${_formatNumber(revenue)}');
    steps.add('  Profit Margin = ${_formatPercent(profitMargin)}');
    steps.add('');

    steps.add('Step 2: Calculate Asset Turnover');
    steps.add('  Asset Turnover = Revenue / Total Assets');
    steps.add('  Asset Turnover = \$${_formatNumber(revenue)} / \$${_formatNumber(totalAssets)}');
    steps.add('  Asset Turnover = ${assetTurnover.toStringAsFixed(2)}x');
    steps.add('');

    steps.add('Step 3: Calculate Financial Leverage');
    steps.add('  Leverage = Total Assets / Shareholders\' Equity');
    steps.add('  Leverage = \$${_formatNumber(totalAssets)} / \$${_formatNumber(shareholdersEquity)}');
    steps.add('  Leverage = ${leverage.toStringAsFixed(2)}x');
    steps.add('');

    final roe = profitMargin * assetTurnover * leverage;
    steps.add('Step 4: Calculate ROE');
    steps.add('  ROE = ${_formatPercent(profitMargin)} × ${assetTurnover.toStringAsFixed(2)} × ${leverage.toStringAsFixed(2)}');
    steps.add('  ROE = ${_formatPercent(roe)}');
    steps.add('');

    steps.add('DuPont Decomposition:');
    steps.add('  Profitability (Margin): ${_formatPercent(profitMargin)}');
    steps.add('  Efficiency (Turnover): ${assetTurnover.toStringAsFixed(2)}x');
    steps.add('  Leverage: ${leverage.toStringAsFixed(2)}x');

    return CalculationResult(
      value: roe,
      steps: steps,
      formula: 'ROE = Profit Margin × Asset Turnover × Financial Leverage',
      givenValues: {
        'Net Income': netIncome,
        'Revenue': revenue,
        'Total Assets': totalAssets,
        'Shareholders\' Equity': shareholdersEquity,
      },
    );
  }

  /// Calculate Gross Profit Margin
  static CalculationResult calculateGrossProfitMargin({
    required double revenue,
    required double costOfGoodsSold,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Revenue = \$${_formatNumber(revenue)}');
    steps.add('  Cost of Goods Sold = \$${_formatNumber(costOfGoodsSold)}');
    steps.add('');

    final grossProfit = revenue - costOfGoodsSold;
    steps.add('Step 1: Calculate Gross Profit');
    steps.add('  Gross Profit = Revenue - COGS');
    steps.add('  Gross Profit = \$${_formatNumber(revenue)} - \$${_formatNumber(costOfGoodsSold)}');
    steps.add('  Gross Profit = \$${_formatNumber(grossProfit)}');
    steps.add('');

    steps.add('Formula: Gross Profit Margin = Gross Profit / Revenue');
    steps.add('');

    final margin = grossProfit / revenue;
    steps.add('Step 2: Calculate Gross Profit Margin');
    steps.add('  Gross Margin = \$${_formatNumber(grossProfit)} / \$${_formatNumber(revenue)}');
    steps.add('  Gross Margin = ${_formatPercent(margin)}');

    return CalculationResult(
      value: margin,
      steps: steps,
      formula: 'Gross Profit Margin = (Revenue - COGS) / Revenue',
      givenValues: {
        'Revenue': revenue,
        'COGS': costOfGoodsSold,
      },
    );
  }

  /// Calculate Net Profit Margin
  static CalculationResult calculateNetProfitMargin({
    required double netIncome,
    required double revenue,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Net Income = \$${_formatNumber(netIncome)}');
    steps.add('  Revenue = \$${_formatNumber(revenue)}');
    steps.add('');

    steps.add('Formula: Net Profit Margin = Net Income / Revenue');
    steps.add('');

    final margin = netIncome / revenue;
    steps.add('Calculation:');
    steps.add('  Net Profit Margin = \$${_formatNumber(netIncome)} / \$${_formatNumber(revenue)}');
    steps.add('  Net Profit Margin = ${_formatPercent(margin)}');

    return CalculationResult(
      value: margin,
      steps: steps,
      formula: 'Net Profit Margin = Net Income / Revenue',
      givenValues: {
        'Net Income': netIncome,
        'Revenue': revenue,
      },
    );
  }

  // ============================================================
  // LEVERAGE RATIOS
  // ============================================================

  /// Calculate Debt-to-Equity Ratio
  static CalculationResult calculateDebtToEquity({
    required double totalDebt,
    required double shareholdersEquity,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Total Debt = \$${_formatNumber(totalDebt)}');
    steps.add('  Shareholders\' Equity = \$${_formatNumber(shareholdersEquity)}');
    steps.add('');

    steps.add('Formula: D/E Ratio = Total Debt / Shareholders\' Equity');
    steps.add('');

    final deRatio = totalDebt / shareholdersEquity;
    steps.add('Calculation:');
    steps.add('  D/E = \$${_formatNumber(totalDebt)} / \$${_formatNumber(shareholdersEquity)}');
    steps.add('  D/E = ${deRatio.toStringAsFixed(2)}');
    steps.add('');

    String interpretation;
    if (deRatio > 2) {
      interpretation = 'D/E > 2: High leverage, potentially risky';
    } else if (deRatio > 1) {
      interpretation = 'D/E 1-2: Moderate leverage';
    } else {
      interpretation = 'D/E < 1: Conservative leverage, primarily equity financed';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: deRatio,
      steps: steps,
      formula: 'D/E Ratio = Total Debt / Shareholders\' Equity',
      givenValues: {
        'Total Debt': totalDebt,
        'Shareholders\' Equity': shareholdersEquity,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate Interest Coverage Ratio
  static CalculationResult calculateInterestCoverage({
    required double ebit,
    required double interestExpense,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  EBIT = \$${_formatNumber(ebit)}');
    steps.add('  Interest Expense = \$${_formatNumber(interestExpense)}');
    steps.add('');

    steps.add('Formula: Interest Coverage = EBIT / Interest Expense');
    steps.add('');

    final coverage = ebit / interestExpense;
    steps.add('Calculation:');
    steps.add('  Interest Coverage = \$${_formatNumber(ebit)} / \$${_formatNumber(interestExpense)}');
    steps.add('  Interest Coverage = ${coverage.toStringAsFixed(2)}x');
    steps.add('');

    String interpretation;
    if (coverage >= 3) {
      interpretation = 'Coverage ≥ 3x: Strong ability to meet interest payments';
    } else if (coverage >= 1.5) {
      interpretation = 'Coverage 1.5-3x: Adequate but monitor closely';
    } else {
      interpretation = 'Coverage < 1.5x: May struggle to meet interest payments';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: coverage,
      steps: steps,
      formula: 'Interest Coverage = EBIT / Interest Expense',
      givenValues: {
        'EBIT': ebit,
        'Interest Expense': interestExpense,
      },
      interpretation: interpretation,
    );
  }

  // ============================================================
  // VALUATION RATIOS
  // ============================================================

  /// Calculate Price-to-Earnings (P/E) Ratio
  static CalculationResult calculatePERatio({
    required double stockPrice,
    required double earningsPerShare,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Stock Price = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Earnings Per Share (EPS) = \$${earningsPerShare.toStringAsFixed(2)}');
    steps.add('');

    steps.add('Formula: P/E Ratio = Stock Price / EPS');
    steps.add('');

    final peRatio = stockPrice / earningsPerShare;
    steps.add('Calculation:');
    steps.add('  P/E = \$${stockPrice.toStringAsFixed(2)} / \$${earningsPerShare.toStringAsFixed(2)}');
    steps.add('  P/E = ${peRatio.toStringAsFixed(2)}x');
    steps.add('');
    steps.add('Investors are paying \$${peRatio.toStringAsFixed(2)} for every \$1 of earnings');

    return CalculationResult(
      value: peRatio,
      steps: steps,
      formula: 'P/E Ratio = Stock Price / EPS',
      givenValues: {
        'Stock Price': stockPrice,
        'EPS': earningsPerShare,
      },
    );
  }

  /// Calculate Price-to-Book (P/B) Ratio
  static CalculationResult calculatePBRatio({
    required double stockPrice,
    required double bookValuePerShare,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Stock Price = \$${stockPrice.toStringAsFixed(2)}');
    steps.add('  Book Value Per Share = \$${bookValuePerShare.toStringAsFixed(2)}');
    steps.add('');

    steps.add('Formula: P/B Ratio = Stock Price / Book Value Per Share');
    steps.add('');

    final pbRatio = stockPrice / bookValuePerShare;
    steps.add('Calculation:');
    steps.add('  P/B = \$${stockPrice.toStringAsFixed(2)} / \$${bookValuePerShare.toStringAsFixed(2)}');
    steps.add('  P/B = ${pbRatio.toStringAsFixed(2)}x');
    steps.add('');

    String interpretation;
    if (pbRatio > 1) {
      interpretation = 'P/B > 1: Market values company above book value (growth expectations)';
    } else {
      interpretation = 'P/B < 1: Market values company below book value (potential value opportunity or distress)';
    }
    steps.add(interpretation);

    return CalculationResult(
      value: pbRatio,
      steps: steps,
      formula: 'P/B Ratio = Stock Price / Book Value Per Share',
      givenValues: {
        'Stock Price': stockPrice,
        'Book Value Per Share': bookValuePerShare,
      },
      interpretation: interpretation,
    );
  }

  /// Calculate EV/EBITDA
  static CalculationResult calculateEVtoEBITDA({
    required double marketCap,
    required double totalDebt,
    required double cash,
    required double ebitda,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Market Cap = \$${_formatNumber(marketCap)}');
    steps.add('  Total Debt = \$${_formatNumber(totalDebt)}');
    steps.add('  Cash = \$${_formatNumber(cash)}');
    steps.add('  EBITDA = \$${_formatNumber(ebitda)}');
    steps.add('');

    final ev = marketCap + totalDebt - cash;
    steps.add('Step 1: Calculate Enterprise Value');
    steps.add('  EV = Market Cap + Total Debt - Cash');
    steps.add('  EV = \$${_formatNumber(marketCap)} + \$${_formatNumber(totalDebt)} - \$${_formatNumber(cash)}');
    steps.add('  EV = \$${_formatNumber(ev)}');
    steps.add('');

    steps.add('Step 2: Calculate EV/EBITDA');
    final evEbitda = ev / ebitda;
    steps.add('  EV/EBITDA = \$${_formatNumber(ev)} / \$${_formatNumber(ebitda)}');
    steps.add('  EV/EBITDA = ${evEbitda.toStringAsFixed(2)}x');

    return CalculationResult(
      value: evEbitda,
      steps: steps,
      formula: 'EV/EBITDA = (Market Cap + Debt - Cash) / EBITDA',
      givenValues: {
        'Market Cap': marketCap,
        'Total Debt': totalDebt,
        'Cash': cash,
        'EBITDA': ebitda,
      },
    );
  }

  /// Calculate Earnings Per Share (EPS)
  static CalculationResult calculateEPS({
    required double netIncome,
    required double preferredDividends,
    required double sharesOutstanding,
  }) {
    final steps = <String>[];

    steps.add('Given:');
    steps.add('  Net Income = \$${_formatNumber(netIncome)}');
    steps.add('  Preferred Dividends = \$${_formatNumber(preferredDividends)}');
    steps.add('  Shares Outstanding = ${_formatNumber(sharesOutstanding)}');
    steps.add('');

    steps.add('Formula: EPS = (Net Income - Preferred Dividends) / Shares Outstanding');
    steps.add('');

    final earningsForCommon = netIncome - preferredDividends;
    steps.add('Step 1: Calculate Earnings Available to Common Shareholders');
    steps.add('  = \$${_formatNumber(netIncome)} - \$${_formatNumber(preferredDividends)}');
    steps.add('  = \$${_formatNumber(earningsForCommon)}');
    steps.add('');

    final eps = earningsForCommon / sharesOutstanding;
    steps.add('Step 2: Calculate EPS');
    steps.add('  EPS = \$${_formatNumber(earningsForCommon)} / ${_formatNumber(sharesOutstanding)}');
    steps.add('  EPS = \$${eps.toStringAsFixed(2)}');

    return CalculationResult(
      value: eps,
      steps: steps,
      formula: 'EPS = (Net Income - Preferred Dividends) / Shares Outstanding',
      givenValues: {
        'Net Income': netIncome,
        'Preferred Dividends': preferredDividends,
        'Shares Outstanding': sharesOutstanding,
      },
    );
  }

  // Helper methods
  static String _formatNumber(double value) {
    if (value.abs() >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(2)}B';
    } else if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    } else if (value.abs() >= 1000) {
      return value.toStringAsFixed(0).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
    return value.toStringAsFixed(2);
  }

  static String _formatPercent(double value) {
    return '${(value * 100).toStringAsFixed(2)}%';
  }
}
